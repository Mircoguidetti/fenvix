// two cases whose `full_case` the converter needs. `sel` takes {a bit of a word of `free`, 0}: 0 or 2, both with a branch, so `free` can be
// written (as the memory of a PicoRV32). `bad` takes {a bit of a word of `m`, 1}: 1 or 3, and 3 has no branch
module part(input clk, input we, input [1:0] a, input [31:0] d, input go, output reg [7:0] q, output reg [7:0] r);
  reg [31:0] m [0:3]; reg [7:0] free [0:3]; reg [1:0] p, sel = 0, bad = 0; reg [7:0] y, z;
  always @* (* full_case *) case (sel) 2'd0: y = 8'h11; 2'd1: y = 8'h22; 2'd2: y = 8'h33; endcase
  always @* (* full_case *) case (bad) 2'd0: z = 8'h11; 2'd1: z = 8'h22; 2'd2: z = 8'h33; endcase
  always @(posedge clk) begin
    p <= a; if (go) sel <= {free[p][3], 1'b0}; if (go) bad <= {m[p][5], 1'b1};
    if (we) m[a] <= d & ~32'h20; if (we) free[a] <= d[15:8]; q <= y; r <= z;
  end
endmodule
