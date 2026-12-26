module gc5(input clk, input signed [7:0] s, input [15:0] u, input [7:0] d, output logic [31:0] o, output e1, e2, e3, e4, e5);
logic signed [15:0] t; assign t = s >>> 2;
logic [3:0] y1, y2; always_comb begin y1 = 0; for (int i = 0; i < 4; i++) y1[i] = (u + 16'(s >>> 2)) > 16'(i * 100); for (int i = 0; i < 4; i++) y2[i] = 16'(u + t) > 16'(i * 100); end assign e1 = y1 != y2;
wire [3:0] z; genvar g; for (g = 0; g < 4; g++) begin : a assign z[g] = (u + 16'(s >>> 2)) > 16'(g * 100); end assign e2 = z != y2;
int c, k; always_comb begin c = 0; k = 0; while (c < 3 && (u[1:0] + 16'(s >>> 2)) > 5) c++; while (k < 3 && 16'(u[1:0] + t) > 5) k++; end assign e3 = c != k;
logic v; always_comb case (u + 16'(s >>> 2)) 16'(u + t): v = 0; default: v = 1; endcase assign e4 = v;
logic w; always_comb if ((u + 16'(s >>> 2)) inside {16'(u + t)}) w = 0; else w = 1; assign e5 = w;
assign o = d;
endmodule
