module m20(input clk, input [3:0] k, input [7:0] d, output logic [7:0] y, output logic [15:0][7:0] o); // slices of packed arrays with variables
logic [15:0][7:0] r; always_ff @(posedge clk) begin r[k -: 1] <= d; r[15:12] <= r[3:0]; o <= {r[7:0], r[15:8]}; y <= r[k][{k[1:0], 1'b0} +: 2]; end endmodule
