import SwiftUI
import Network
import MetalKit
import Combine

struct Light {
    var position: SIMD3<Float>
    var padding1: Float = 0
    var color: SIMD3<Float>
    var padding2: Float = 0
    var intensity: Float
}

struct Material {
    var ambientColor: SIMD3<Float>
    var padding1: Float = 0
    var diffuseColor: SIMD3<Float>
    var padding2: Float = 0
    var specularColor: SIMD3<Float>
    var shininess: Float
}

struct Uniforms {
    var modelViewProjectionMatrix: simd_float4x4
    var modelMatrix: simd_float4x4
}

class UDPListener: ObservableObject {
    @Published var receivedMessage: String = "Awaiting data..."
    @Published var gyroscopeData: SIMD3<Float> = .zero
    private var listener: NWListener?
    private var connection: NWConnection?
    init() {
        do {
            listener = try NWListener(using: .udp, on: 5555)
            listener?.newConnectionHandler = { [weak self] conn in
                self?.connection = conn
                self?.connection?.stateUpdateHandler = { if case .ready = $0 { self?.receive() } }
                self?.connection?.start(queue: .global(qos: .background))
            }
            listener?.start(queue: .global(qos: .background))
        } catch { print(error) }
    }
    private func receive() {
        connection?.receiveMessage { [weak self] d, _, c, _ in
            if let d = d, let m = String(data: d, encoding: .utf8) {
                DispatchQueue.main.async { self?.receivedMessage = m; self?.parse(m) }
            }
            if !c { self?.receive() }
        }
    }
    private func parse(_ m: String) {
        let components = m.split(separator: ";")
        for component in components {
            if component.hasPrefix("G:") {
                let v = component.dropFirst(2).split(separator: ",").compactMap { Float($0.trimmingCharacters(in: .whitespaces)) }
                if v.count == 3 { self.gyroscopeData = SIMD3<Float>(v[0], v[1], v[2]) }
            }
        }
    }
}

struct VertexData { var pos: SIMD3<Float>; var normal: SIMD3<Float> }

class OrbRenderer: NSObject, MTKViewDelegate {
    var device: MTLDevice!, queue: MTLCommandQueue!, pipe: MTLRenderPipelineState!
    var vBuf: MTLBuffer!, iBuf: MTLBuffer!, uBuf: MTLBuffer!, lBuf: MTLBuffer!, mBuf: MTLBuffer!
    var indexCount = 0, rot: SIMD3<Float> = .zero
    var proj = matrix_identity_float4x4
    var projMatrix = matrix_identity_float4x4
    var viewMatrix = simd_float4x4(columns: (SIMD4<Float>(1,0,0,0), SIMD4<Float>(0,1,0,0), SIMD4<Float>(0,0,1,0), SIMD4<Float>(0,0,-2,1)))

    init(device: MTLDevice) {
        self.device = device
        self.queue = device.makeCommandQueue()
        self.uBuf = device.makeBuffer(length: MemoryLayout<Uniforms>.size, options: [])
        self.lBuf = device.makeBuffer(length: MemoryLayout<Light>.size, options: [])
        self.mBuf = device.makeBuffer(length: MemoryLayout<Material>.size, options: [])
        super.init()
        
        // Initialize projection matrix (will be updated on first draw)
        let aspect: Float = 1.0
        let fov = Float.pi / 4.0
        let near: Float = 0.1
        let far: Float = 100.0
        let f = 1.0 / tanf(fov / 2.0)
        proj = simd_float4x4(columns: (
            SIMD4<Float>(f / aspect, 0, 0, 0),
            SIMD4<Float>(0, f, 0, 0),
            SIMD4<Float>(0, 0, (far + near) / (near - far), -1),
            SIMD4<Float>(0, 0, (2 * far * near) / (near - far), 0)
        ))
        
        setupMesh()
        setupPipeline()
        
        print("[OrbRenderer] Initialized with \(indexCount) indices")
    }
    
    private func setupMesh() {
        let res = 16  // Reduced for debugging
        var verts: [VertexData] = []
        var inds: [UInt16] = []
        
        // Generate cube vertices for visibility test
        let cubeVerts: [SIMD3<Float>] = [
            // Front
            SIMD3<Float>(-0.5, -0.5,  0.5), SIMD3<Float>( 0.5, -0.5,  0.5), SIMD3<Float>( 0.5,  0.5,  0.5), SIMD3<Float>(-0.5,  0.5,  0.5),
            // Back
            SIMD3<Float>(-0.5, -0.5, -0.5), SIMD3<Float>(-0.5,  0.5, -0.5), SIMD3<Float>( 0.5,  0.5, -0.5), SIMD3<Float>( 0.5, -0.5, -0.5),
            // Top
            SIMD3<Float>(-0.5,  0.5, -0.5), SIMD3<Float>(-0.5,  0.5,  0.5), SIMD3<Float>( 0.5,  0.5,  0.5), SIMD3<Float>( 0.5,  0.5, -0.5),
            // Bottom
            SIMD3<Float>(-0.5, -0.5, -0.5), SIMD3<Float>( 0.5, -0.5, -0.5), SIMD3<Float>( 0.5, -0.5,  0.5), SIMD3<Float>(-0.5, -0.5,  0.5),
            // Right
            SIMD3<Float>( 0.5, -0.5, -0.5), SIMD3<Float>( 0.5,  0.5, -0.5), SIMD3<Float>( 0.5,  0.5,  0.5), SIMD3<Float>( 0.5, -0.5,  0.5),
            // Left
            SIMD3<Float>(-0.5, -0.5, -0.5), SIMD3<Float>(-0.5, -0.5,  0.5), SIMD3<Float>(-0.5,  0.5,  0.5), SIMD3<Float>(-0.5,  0.5, -0.5),
        ]
        
        for p in cubeVerts {
            verts.append(VertexData(pos: p, normal: p))
        }
        
        // Cube indices
        let cubeInds: [UInt16] = [
            0,1,2, 0,2,3,  // Front
            4,5,6, 4,6,7,  // Back
            8,9,10, 8,10,11, // Top
            12,13,14, 12,14,15, // Bottom
            16,17,18, 16,18,19, // Right
            20,21,22, 20,22,23, // Left
        ]
        
        inds = cubeInds
        
        vBuf = device.makeBuffer(bytes: verts, length: verts.count * MemoryLayout<VertexData>.stride, options: .storageModeShared)
        iBuf = device.makeBuffer(bytes: inds, length: inds.count * MemoryLayout<UInt16>.stride, options: .storageModeShared)
        indexCount = inds.count
        
        print("[OrbRenderer] Cube mesh: \(verts.count) verts, \(indexCount) indices")
    }
    
    private func setupPipeline() {
        print("[OrbRenderer] Setting up pipeline...")
        
        guard let lib = device.makeDefaultLibrary() else {
            print("[OrbRenderer] ERROR: Failed to load default library")
            return
        }
        print("[OrbRenderer] Library loaded")
        
        guard let vertFunc = lib.makeFunction(name: "vertex_main"),
              let fragFunc = lib.makeFunction(name: "fragment_main") else {
            print("[OrbRenderer] ERROR: Failed to load shader functions")
            print("[OrbRenderer] Available functions: \(lib.functionNames)")
            return
        }
        print("[OrbRenderer] Shader functions loaded")
        
        let desc = MTLRenderPipelineDescriptor()
        desc.vertexFunction = vertFunc
        desc.fragmentFunction = fragFunc
        desc.colorAttachments[0].pixelFormat = .bgra8Unorm
        desc.depthAttachmentPixelFormat = .invalid
        
        let vd = MTLVertexDescriptor()
        vd.attributes[0].format = .float3
        vd.attributes[0].offset = 0
        vd.attributes[0].bufferIndex = 0
        vd.attributes[1].format = .float3
        vd.attributes[1].offset = 12
        vd.attributes[1].bufferIndex = 0
        vd.layouts[0].stride = 24
        desc.vertexDescriptor = vd
        
        do {
            pipe = try device.makeRenderPipelineState(descriptor: desc)
            print("[OrbRenderer] Pipeline created successfully")
        } catch {
            print("[OrbRenderer] ERROR: Failed to create pipeline: \(error)")
        }
        
        print("[OrbRenderer] indexCount = \(indexCount), vBuf = \(vBuf != nil), iBuf = \(iBuf != nil)")
    }
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        let aspect = Float(size.width / size.height)
        let fov = Float.pi / 4.0
        let near: Float = 0.1
        let far: Float = 100.0
        let f = 1.0 / tanf(fov / 2.0)
        
        // Standard perspective projection matrix
        proj = simd_float4x4(columns: (
            SIMD4<Float>(f / aspect, 0, 0, 0),
            SIMD4<Float>(0, f, 0, 0),
            SIMD4<Float>(0, 0, (far + near) / (near - far), -1),
            SIMD4<Float>(0, 0, (2 * far * near) / (near - far), 0)
        ))
        
        // View matrix - camera at (0, 0, 3) looking at origin
        viewMatrix = simd_float4x4(columns: (
            SIMD4<Float>(1, 0, 0, 0),
            SIMD4<Float>(0, 1, 0, 0),
            SIMD4<Float>(0, 0, 1, 0),
            SIMD4<Float>(0, 0, -3, 1)
        ))
        
        print("[OrbRenderer] Projection updated: aspect=\(aspect)")
    }
    
    func draw(in v: MTKView) {
        guard let d = v.currentDrawable, let r = v.currentRenderPassDescriptor else { 
            print("[OrbRenderer] draw: no drawable")
            return 
        }
        guard pipe != nil else {
            print("[OrbRenderer] draw: pipeline is nil")
            return
        }
        print("[OrbRenderer] Drawing frame...")
        
        let c = cosf(rot.y)
        let s = sinf(rot.y)
        let model = simd_float4x4(columns: (
            SIMD4<Float>(c, 0, -s, 0),
            SIMD4<Float>(0, 1, 0, 0),
            SIMD4<Float>(s, 0, c, 0),
            SIMD4<Float>(0, 0, 0, 1)
        ))
        
        var uniforms = Uniforms(modelViewProjectionMatrix: proj * viewMatrix * model, modelMatrix: model)
        uBuf.contents().copyMemory(from: &uniforms, byteCount: MemoryLayout<Uniforms>.size)
        
        var light = Light(position: SIMD3<Float>(2, 2, 2), color: SIMD3<Float>(1, 1, 1), intensity: 1.0)
        lBuf.contents().copyMemory(from: &light, byteCount: MemoryLayout<Light>.size)
        
        var material = Material(
            ambientColor: SIMD3<Float>(0.1, 0.1, 0.1),
            diffuseColor: SIMD3<Float>(0.8, 0.8, 0.8),
            specularColor: SIMD3<Float>(1, 1, 1),
            shininess: 64.0
        )
        mBuf.contents().copyMemory(from: &material, byteCount: MemoryLayout<Material>.size)
        
        let b = queue.makeCommandBuffer()!
        let e = b.makeRenderCommandEncoder(descriptor: r)!
        e.setRenderPipelineState(pipe)
        e.setVertexBuffer(vBuf, offset: 0, index: 0)
        e.setVertexBuffer(uBuf, offset: 0, index: 1)
        e.setFragmentBuffer(lBuf, offset: 0, index: 1)
        e.setFragmentBuffer(mBuf, offset: 0, index: 2)
        e.drawIndexedPrimitives(type: .triangle, indexCount: indexCount, indexType: .uint16, indexBuffer: iBuf, indexBufferOffset: 0)
        e.endEncoding()
        b.present(d)
        b.commit()
    }
}

struct MetalView: UIViewRepresentable {
    @ObservedObject var udp: UDPListener
    func makeUIView(context: Context) -> MTKView {
        let v = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        v.delegate = context.coordinator.renderer
        v.clearColor = MTLClearColor(red: 0.9, green: 0.7, blue: 0.5, alpha: 1.0)  // Bright background
        v.colorPixelFormat = .bgra8Unorm
        v.framebufferOnly = false
        v.isPaused = false
        v.enableSetNeedsDisplay = false
        return v
    }
    func updateUIView(_ v: MTKView, context: Context) { context.coordinator.renderer.rot = udp.gyroscopeData }
    func makeCoordinator() -> Coordinator { Coordinator() }
    class Coordinator: NSObject {
        var renderer = OrbRenderer(device: MTLCreateSystemDefaultDevice()!)
    }
}

struct ContentView: View {
    @StateObject var udp = UDPListener()
    var body: some View {
        ZStack {
            // Fallback background when Metal fails
            Color(red: 0.95, green: 0.85, blue: 0.7)
                .ignoresSafeArea()
            
            MetalView(udp: udp)
                .ignoresSafeArea()
                .blendMode(.normal)
            
            VStack {
                Text("GodStack Eye")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.black)
                
                Text("UDP: \(udp.receivedMessage)")
                    .font(.caption)
                    .foregroundColor(.green)
                
                Spacer()
            }
            .padding()
        }
    }
}
