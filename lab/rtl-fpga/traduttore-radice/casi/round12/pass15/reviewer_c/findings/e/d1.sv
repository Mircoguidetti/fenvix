module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
initial o <= #5 7; always_ff @(posedge clk) o2 <= #1 o;
endmodule
