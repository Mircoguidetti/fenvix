import sys
n=int(sys.argv[1])
print("module t(input clk, input [63:0] a, input [7:0] d, output logic [7:0] o);")
print(" logic l; always_latch if (!clk) l = ~a[0];")
print(" wire w0 = l;")
for i in range(1,n): print(f" wire w{i} = w{i-1} ^ a[{i%64}];")
print(f" wire r = w{n-1};")
print(" always_ff @(posedge clk or posedge r) if (r) o <= 0; else o <= d;\nendmodule")
