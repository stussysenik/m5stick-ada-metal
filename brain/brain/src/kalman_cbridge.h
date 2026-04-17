#ifndef KALMAN_CBRIDGE_H
#define KALMAN_CBRIDGE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    float x;
    float y;
    float z;
} Vector3;

typedef struct {
    float m[3][3];
} Matrix3x3;

typedef struct {
    Vector3 state;
    Matrix3x3 covariance;
} KalmanState;

void kalman_init(KalmanState* state, float init_x, float init_y, float init_z);
void kalman_predict(KalmanState* state, float dt);
void kalman_update(KalmanState* state, float z_x, float z_y, float z_z);
Vector3 kalman_get_state(const KalmanState* state);

#ifdef __cplusplus
}
#endif

#endif