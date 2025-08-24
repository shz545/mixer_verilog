import numpy as np
import os

print("Current working directory:", os.getcwd())

# 讀取 Q8.8 十六進位 mem 檔案
def read_mem(filename, shape):
    if not os.path.exists(filename):
        raise FileNotFoundError(f"檔案不存在: {filename}")
    arr = []
    with open(filename, 'r') as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith('//'):
                val = int(line, 16)
                if val >= 0x8000:
                    val -= 0x10000  # 16-bit two's complement
                arr.append(val)
    arr = np.array(arr, dtype=np.int16)
    if len(arr) != np.prod(shape):
        raise ValueError(f"資料長度與 shape 不符: {len(arr)} vs {shape}")
    return arr.reshape(shape)

# Q8.8 dense layer with bias
def dense_q88(input_arr, weight_arr, bias_arr, saturate=True):
    H, I = input_arr.shape
    O = bias_arr.shape[0]
    out = np.zeros((H, O), dtype=np.int32)
    for h in range(H):
        for o in range(O):
            acc = np.dot(input_arr[h], weight_arr[:, o])  # Q8.8 * Q8.8 = Q16.16
            acc += int(bias_arr[o]) << 8  # bias 是 Q8.8，加到 Q16.16
            if saturate:
                acc = np.clip(acc, -2**23, 2**23 - 1)  # 防止 overflow
            out[h, o] = acc >> 8  # Q16.16 → Q8.8
    return out.astype(np.int16)

# 輸出成 .mem 檔案
def write_mem(filename, arr):
    with open(filename, 'w') as f:
        for val in arr.flatten():
            f.write(f"{np.uint16(val):04X}\n")
    print("輸出完成:dense_0_out.mem")

# === 主流程 ===
input_arr  = read_mem("D:/vivado_project/test_project_1/test_project_1.srcs/sim_1/imports/Downloads/test_1.mem", (128, 64))
weight_arr = read_mem("D:/vivado_project/test_project_1/test_project_1.srcs/sources_1/import/kernel/MixerBlock_0_token_mixing_Dense_0_kernel.mem", (64, 64))
bias_arr   = read_mem("D:/vivado_project/test_project_1/test_project_1.srcs/sources_1/import/kernel/MixerBlock_0_token_mixing_Dense_0_bias.mem", (64,))

output_arr = dense_q88(input_arr, weight_arr, bias_arr)
write_mem("dense_0_out.mem", output_arr)
