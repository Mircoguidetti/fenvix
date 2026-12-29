
module t1039(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][6:0] ia, ib, output logic [20:0] o0, output logic [20:0] o1, output logic [20:0] o2, output logic [20:0] o3);
  logic [2:0][6:0] x1;
  typedef struct packed {logic [1:0] i; logic [6:0] d; logic v;} ty_2;
  ty_2 st3 [3];
  logic [2:0][6:0] x4;
  logic [2:0][6:0] x5;
  logic [2:0][6:0] x6;
  logic [2:0] sy7;
  logic tg8;
  logic [2:0][6:0] h9;
  for (genvar i=0;i<3;i++) assign st3[i] = '{i:2'(2-i), d:ia[i], v:be[i]};
  always_comb begin x1 = ib; for (int i=0;i<3;i++) if (st3[i].v) x1[st3[i].i] = st3[i].d; end
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x4[i] = ib[i] + ia[i]; 2'd1: x4[i] = 7'((8'(ib[i]) + 8'(ia[i])) >> 1); 2'd2: x4[i] = ib[i] < 0 ? -ib[i] : ib[i]; default: x4[i] = ib[i] >> ia[i][2:0]; endcase end
  function automatic logic [2:0] lz5(input logic [6:0] x); logic [2:0] r; r = '0; for (int i=6;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx5 logic [2:0] n; assign n = lz5(x4[i]); always_comb begin x5[i] = x4[i] << n; x5[i][2:0] = x5[i][2:0] ^ n[2:0]; end end
  always_ff @(posedge clk) if (v) begin tg8 <= ~tg8; h9 <= x4; end
  always_ff @(posedge clk2) begin sy7 <= {sy7[1:0], tg8}; if (sy7[2]^sy7[1]) x6 <= h9; end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x6;
endmodule
