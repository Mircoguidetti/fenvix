module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] v[4]; sub u0(v[0:1]), u1(v[2:3]); assign q = v[0]^v[3], r = v[1]^v[2]; endmodule module sub(output logic [7:0] o[2]); assign o[0] = 8'd5, o[1] = 8'd9;
endmodule
