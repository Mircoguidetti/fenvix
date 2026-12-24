module c6(input clk, input [3:0] d, input rst, output logic [3:0] o, output logic [3:0] t);
  wire [3:0] y = t + 4'd1;
  always @(posedge clk or posedge rst) if (rst) begin t = 0; o <= y; end else begin t = d; o <= y; end
endmodule
