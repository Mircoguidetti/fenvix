package dd7_p; typedef enum logic [1:0] {A,B,C} st_t; parameter int W = 8; function automatic int cl(int x); cl = 0; while (2**cl < x) cl++; endfunction endpackage
module dd7_s import dd7_p::*; #(parameter W2 = 3, parameter type T = logic [3:0], parameter logic [3:0] K = '1, Z = 4'd3, localparam Q = W2 + 1)(input T a, output T b, input st_t s); assign b = s == A ? a + K : a + Z + Q; endmodule
module dd7 import dd7_p::*; (input clk, input [7:0] a, output logic [7:0] q); st_t s; wire [3:0] o; wire [7:0] p;
 dd7_s #(.W2(cl(9)), .K(4'd3 + 1'b1)) u(.a(a[3:0]), .b(o), .s(s)); dd7_s #(5, logic [7:0], '0, 8'd7) v(.a(a), .b(p), .s(s)); dd7_s #(.T(logic [3:0]), .W2(6'd4*2)) x(.a(a[3:0]), .b(), .s());
 always_ff @(posedge clk) begin q <= o + p; s <= s.next(); end endmodule
