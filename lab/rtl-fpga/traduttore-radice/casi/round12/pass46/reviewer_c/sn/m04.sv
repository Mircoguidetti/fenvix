module m04(input clk, rst_n, input [3:0] r, output logic [3:0] g, output logic [1:0] gi); // round robin with double width subtraction
logic [3:0] b; wire [7:0] dr = {r, r}, dg = dr & ~(dr - 8'(b)); assign g = dg[3:0] | dg[7:4]; always_comb begin gi = 'x; unique case (g) 4'b0001: gi = 0; 4'b0010: gi = 1; 4'b0100: gi = 2; 4'b1000: gi = 3; default: gi = '0; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) b <= 4'b1; else if (|r) b <= {g[2:0], g[3]}; endmodule
