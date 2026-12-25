module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
always_ff @(posedge clk) o <= #1 a; always_ff @(negedge clk) o2 <= #1 o;
endmodule
