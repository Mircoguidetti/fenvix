module partial_table(input clk, input [1:0] a, input b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
  localparam logic [7:0] T [2][4] = '{'{1, 2, 3, 4}, '{default: 8'h77}}; localparam logic signed [7:0] S [0:3] = '{-1, 2, -3, 4};
  always @(posedge clk) begin y <= T[b][a]; z <= S[a] >>> 1; end
endmodule
