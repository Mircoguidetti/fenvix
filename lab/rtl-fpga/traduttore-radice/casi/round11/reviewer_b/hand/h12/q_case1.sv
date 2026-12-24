//C clk=2
module q_case1(input clk, input [3:0] r, output reg [1:0] g, output reg v); always @(posedge clk) begin v <= 1; case (1'b1) r[0]: g <= 0; r[1]: g <= 1; r[2] & ~r[3]: g <= 2; r[3]: g <= 3; default: v <= 0; endcase end endmodule
