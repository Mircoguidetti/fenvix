import sys
L,n=int(sys.argv[1]),int(sys.argv[2])
print(f"module t(input clk, input [63:0] a, input [7:0] d, output logic [{L-1}:0] o);")
for l in range(L):
    print(f" logic l{l}; always_latch if (!clk) l{l} = ~a[{l%64}];\n wire w{l}_0 = l{l};")
    for i in range(1,n): print(f" wire w{l}_{i} = w{l}_{i-1} ^ a[{(i+l)%64}];")
    print(f" always_ff @(posedge clk or posedge w{l}_{n-1}) if (w{l}_{n-1}) o[{l}] <= 0; else o[{l}] <= d[{l%8}];")
print("endmodule")
