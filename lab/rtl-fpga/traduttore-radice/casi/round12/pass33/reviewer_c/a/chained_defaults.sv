module a(input [3:0] e = 4'd9, output [3:0] z); assign z = e; endmodule
module s(input [3:0] e = 4'd2, output [3:0] z, output logic [3:0] n); a x(.e, .z); always @(e) n = n + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] w; always_ff @(posedge clk) w <= w + d; s u(.e(w), .z(o), .n); endmodule
