module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q = 1; wire [7:0] v = {8{q}}; always_ff @(posedge clk) q <= en; always @(v) o = v ^ a; always_ff @(posedge v[3]) o2 <= o2 + 1;
endmodule
