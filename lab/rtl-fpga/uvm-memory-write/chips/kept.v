// a `full_case` that the converter needs, whose selector is a register that takes a word of a memory: a value without a branch goes to the last one in the engine, so no
// word of `m` can be written (found by the review of the plan). Nothing of `free` reaches the selector
module kept(input clk, input we, input [1:0] a, input [31:0] d, output reg [7:0] q, output reg [7:0] r);
  reg [31:0] m [0:3]; reg [7:0] free [0:3]; reg [1:0] p; reg [7:0] y;
  reg [31:0] sel;
  always @* begin
    (* full_case *) case (sel[1:0])
      2'd0: y = 8'h11;
      2'd1: y = 8'h22;
      2'd2: y = 8'h33;
    endcase
  end
  always @(posedge clk) begin p <= a; sel <= m[p]; if (we) m[a] <= d[1:0] == 3 ? 0 : d; if (we) free[a] <= d[15:8]; q <= y; r <= free[p]; end
endmodule
