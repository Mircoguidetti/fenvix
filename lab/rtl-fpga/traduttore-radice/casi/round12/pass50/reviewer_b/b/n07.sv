// clock that is data too, reset in second position, set and reset
module n07(input logic ck, arst_n, aset, d, input logic [3:0] x, output logic q, output logic [3:0] y, output logic div, obs);
  always_ff @(posedge ck, negedge arst_n, posedge aset) if (!arst_n) q <= 0; else if (aset) q <= 1; else q <= d;
  always_ff @(posedge ck or negedge arst_n) if (!arst_n) y <= 0; else y <= y + x + {3'b0, aset};
  always_ff @(posedge ck or negedge arst_n) if (!arst_n) div <= 0; else div <= ~div;
  assign obs = ck ? q : d;
endmodule
