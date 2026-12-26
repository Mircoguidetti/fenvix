// four cases whose `full_case` the converter needs. `sel` takes {a bit of a word of `free`, 0}: 0 or 2, both with a branch, so `free` can be
// written (as the memory of a PicoRV32). The others can come to a value without a branch: `bad` takes {a bit of a word of `m`, 1}, 1 or 3, and 3 has
// none; `high` takes {a bit of `n`, 0}, 0 or 2, and 2 has none; `two` takes {two bits of `k`, 0}, and 2 and 4 have none
module part(input clk, input we, input [1:0] a, input [31:0] d, input go, output reg [7:0] q, output reg [7:0] r, output reg [7:0] s, output reg [7:0] t);
  reg [31:0] m [0:3]; reg [7:0] free [0:3]; reg [7:0] n [0:3]; reg [7:0] k [0:3];
  reg [1:0] p, sel = 0, bad = 0, high = 0; reg [2:0] two = 0; reg [7:0] y, z, x, w;
  always @* (* full_case *) case (sel) 2'd0: y = 8'h11; 2'd1: y = 8'h22; 2'd2: y = 8'h33; endcase
  always @* (* full_case *) case (bad) 2'd0: z = 8'h11; 2'd1: z = 8'h22; 2'd2: z = 8'h33; endcase
  always @* (* full_case *) case (high) 2'd0: x = 8'h11; 2'd1: x = 8'h22; endcase
  always @* (* full_case *) case (two) 3'd0: w = 8'h11; 3'd6: w = 8'h22; endcase
  always @(posedge clk) begin
    p <= a; if (go) sel <= {free[p][3], 1'b0}; if (go) bad <= {m[p][5], 1'b1}; if (go) high <= {n[p][2], 1'b0}; if (go) two <= {k[p][1:0], 1'b0};
    if (we) begin m[a] <= d & ~32'h20; free[a] <= d[15:8]; n[a] <= d[23:16] & ~8'h04; k[a] <= {d[30:25], d[24], d[24]}; end
    q <= y; r <= z; s <= x; t <= w;
  end
endmodule
