// scritture solo bit con indice largo su potenza di 2
module ix6(input clk, input [7:0] x, input [5:0] i6, input signed [3:0] s4, output reg [31:0] r, output reg [15:0] t);
  always @(posedge clk) begin
    r[i6] <= x[1];
    t[s4 - 2] <= x[0];
  end
endmodule
