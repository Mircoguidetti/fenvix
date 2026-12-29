// a swr reset in "and" with the input reset: the reset of the block is made by logic
module t(input clk, arst_n, input swr, input [15:0] d, input en, output reg [15:0] acc, output reg [7:0] n, output reg [1:0] st, output reg full);
  reg sr; always @(posedge clk or negedge arst_n) if (!arst_n) sr <= 0; else sr <= swr; wire rn = arst_n & ~sr;
  always @(posedge clk or negedge rn) if (!rn) begin acc <= 0; n <= 0; st <= 0; full <= 0; end else begin case (st) 0: if (en) st <= 1; 1: begin acc <= acc + d; n <= n + 1; if (n == 8'd99) st <= 2; end 2: begin acc <= acc - d; if (acc < d) st <= 3; end 3: begin full <= 1; st <= 0; end endcase end
endmodule
