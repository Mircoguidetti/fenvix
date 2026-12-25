module d4s(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) o <= a; endmodule
module d4(input clk, input [3:0] a, output [3:0] y);
  wire [3:0] w = 4'd0; d4s u(.clk, .a, .o(w)); assign y = w;
endmodule
