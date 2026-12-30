// true dual port + write-first with blocking, byte enables, rom from initial, multi bank mem [bank][addr]
module tdp #(parameter D = 64, W = 16) (input logic ca, cb, input logic ea, eb, wa, wb, input logic [$clog2(D)-1:0] aa, ab, input logic [W-1:0] da, db, output logic [W-1:0] qa, qb);
  reg [W-1:0] ram [D-1:0];
  always @(posedge ca) if (ea) begin if (wa) begin ram[aa] = da; end qa <= ram[aa]; end
  always @(posedge cb) if (eb) begin if (wb) ram[ab] = db; qb <= ram[ab]; end
endmodule
module d01 (input logic ca, cb, input logic [3:0] e, w, input logic [1:0] b, bb, input logic [5:0] aa, ab, input logic [15:0] da, db, output logic [15:0] qa, qb, qr, input logic [4:0] ri, output logic [23:0] cf, output logic [31:0] qm);
  tdp u (.ca, .cb, .ea(e[0]), .eb(e[1]), .wa(w[0]), .wb(w[1]), .aa, .ab, .da, .db, .qa, .qb);
  logic [23:0] rom [0:31]; initial begin for (int i = 0; i < 32; i++) rom[i] = 24'(i * i * 1000 - 77 * i) ^ {i[4:0], 19'h5a5a5}; rom[7] = 24'habcdef; end
  always_ff @(posedge ca) cf <= rom[ri];
  logic [3:0][7:0] mm [4][64]; logic [1:0] bq; logic [5:0] aq;
  always_ff @(posedge ca) begin bq <= bb; aq <= ab; for (int k = 0; k < 4; k++) if (e[k]) mm[b][aa][k] <= k[0] ? da[7:0] : db[15:8]; end
  assign qm = mm[bq][aq]; 
  logic [15:0] lm [8]; for (genvar i = 0; i < 8; i++) begin : l always_latch if (!ca && w[2] && aa[2:0] == i) lm[i] = da; end
  assign qr = lm[ab[2:0]];
endmodule
