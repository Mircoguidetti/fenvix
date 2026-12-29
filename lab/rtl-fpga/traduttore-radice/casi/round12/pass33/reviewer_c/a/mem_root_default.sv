module s(input [3:0] e = 4'd2, output [3:0] z, output logic [3:0] n); assign z = e; always @(e) n = n + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] w [0:3]; always_ff @(posedge clk) w[d[1:0]] <= d; s u(.e(w[1]), .z(o), .n); endmodule
