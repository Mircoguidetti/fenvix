// a chip whose `full_case` meets by itself a value without a branch, late: after 1,000 cycles state 2 shows a word of `m`, then state 3 has no branch.
// There the simulator keeps the old `y` and the engine goes on reading the word: a write from outside is seen in the engine alone, so the first write says it
module timeout(input clk, input we, input [1:0] a, input [31:0] d, output reg [7:0] q);
  reg [7:0] m [0:3]; reg [1:0] sel = 0; reg [7:0] y; reg [9:0] cnt = 0;
  always @* (* full_case *) case (sel) 2'd0: y = 8'h11; 2'd1: y = 8'h22; 2'd2: y = m[1]; endcase
  always @(posedge clk) begin
    q <= y; if (we) m[{a[1], 1'b0}] <= d[7:0]; cnt <= cnt + 1;
    case (sel) 0: sel <= 1; 1: if (cnt == 1000) sel <= 2; 2: sel <= 3; default: ; endcase
  end
endmodule
