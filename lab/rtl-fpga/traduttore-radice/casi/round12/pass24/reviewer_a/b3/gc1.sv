module gc1(input clk, input [7:0] d, output logic [31:0] o, output e1, e2, e3, e4, e5);
localparam logic signed [7:0] S = -8'sd16; localparam logic [15:0] U = 16'd20;
// 16'(S >>> 2) = fffc ; U + that = 16 
wire [U + 16'(S >>> 2) : 0] w = '1; assign e1 = 32'(w) != 32'h1ffff;
logic [7:0] m [U + 16'(S / 4)]; assign e2 = $size(m) != 16;
int c; always_comb begin c = 0; for (int i = 0; i < U + 16'(S >>> 2); i++) c++; end assign e3 = c != 16;
wire [31:0] g; genvar i; generate for (i = 0; i < U + 16'(S >>> 2); i = i + 1) begin : a assign g[i] = 1; end endgenerate
assign g[31:16] = 0; assign e4 = g != 32'hffff;
sub #(U + 16'(S >>> 2)) s(e5);
always_comb begin m[0] = d; o = m[0]; end
endmodule
module sub #(parameter int P = 1)(output e); assign e = P != 16; endmodule
