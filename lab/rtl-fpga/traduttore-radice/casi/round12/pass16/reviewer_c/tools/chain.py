import sys
n=int(sys.argv[1]); kind=sys.argv[2]; name=sys.argv[3]
L=[f"module {name}(input clk, input signed [31:0] a, input signed [31:0] b, output logic [31:0] o);"," wire signed [31:0] w0 = a;"]
for i in range(1,n): L.append(f" wire signed [31:0] w{i} = w{i-1} + (w{i-1} >>> {i%5+1});")
if kind=="one": L.append(f" localparam signed [31:0] D = 1; assign o = w{n-1} / D;")
if kind=="dead": L.append(f" wire signed [31:0] u = w{n-1} / b; assign o = w{n-1};")
if kind=="same": L.append(f" assign o = w{n-1} / w{n-1};")
if kind=="zero": L.append(f" wire signed [31:0] z = 0; assign o = z / w{n-1};")
if kind=="mux": L.append(f" localparam E = 0; wire signed [31:0] u = w{n-1} / b; assign o = E ? u : w{n-1};")
L.append("endmodule"); print("\n".join(L))
