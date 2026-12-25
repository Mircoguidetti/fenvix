module oa3(input clk, input reset, input [3:0] req, output reg [3:0] gnt, output reg [1:0] idx);
 reg [3:0] mask; reg [3:0] m; integer i; reg found;
 always @(*) begin m = req & mask; if (m == 0) m = req; gnt = 0; idx = 0; found = 0; for (i = 0; i < 4; i = i + 1) if (!found && m[i]) begin gnt[i] = 1; idx = i[1:0]; found = 1; end end
 always @(posedge clk) if (reset) mask <= 4'hf; else if (found) for (i = 0; i < 4; i = i + 1) mask[i] <= (i > idx);
endmodule
