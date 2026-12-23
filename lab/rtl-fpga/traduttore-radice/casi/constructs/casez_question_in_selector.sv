module casez_question_in_selector(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) casez ({a, b, c}) 6'b1?????: q <= 1; 6'b01??1?: q <= 2; 6'b0011zz: q <= 3; default: q <= 0; endcase
endmodule

