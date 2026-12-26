// a `full_case` that the converter needs, whose selector is a wire with a word of a memory: a value without a branch goes to the last one in the engine, so no
// word of `m` can be written (found by the review of the plan). `free` cannot be written either: with a wire the rule closes everything
module every(input clk, input we, input [1:0] a, input [31:0] d, output reg [7:0] q, output reg [7:0] r);
  reg [31:0] m [0:3]; reg [7:0] free [0:3]; reg [1:0] p; reg [7:0] y;
  wire [31:0] sel = m[p];
  always @* begin
    (* full_case *) case (sel[1:0])
      2'd0: y = 8'h11;
      2'd1: y = 8'h22;
      2'd2: y = 8'h33;
    endcase
  end
  always @(posedge clk) begin p <= a; if (we) m[a] <= d[1:0] == 3 ? 0 : d; if (we) free[a] <= d[15:8]; q <= y; r <= free[p]; end
endmodule
