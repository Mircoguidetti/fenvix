// clock divider, glitch-free clock mux, scan mux, lockup on the falling edge, dual clock memory
module g03 (input logic clka, clkb, rst_n, sel, se, input logic [3:0] si, input logic [7:0] d, input logic we, input logic [4:0] wa, ra, output logic [7:0] q, output logic [3:0] so, output logic [7:0] cnt, output logic dv);
  logic a1, a2, b1, b2, ck; logic [1:0] div; logic [7:0] mem [32]; logic lk; logic [3:0] sr;
  always_ff @(posedge clka or negedge rst_n) if (!rst_n) a1 <= 0; else a1 <= ~sel & ~b2; always_ff @(negedge clka or negedge rst_n) if (!rst_n) a2 <= 0; else a2 <= a1;
  always_ff @(posedge clkb or negedge rst_n) if (!rst_n) b1 <= 0; else b1 <= sel & ~a2; always_ff @(negedge clkb or negedge rst_n) if (!rst_n) b2 <= 0; else b2 <= b1;
  assign ck = (clka & a2) | (clkb & b2); always_ff @(posedge ck or negedge rst_n) if (!rst_n) cnt <= 0; else cnt <= cnt + 1;
  always_ff @(posedge clka or negedge rst_n) if (!rst_n) div <= 0; else div <= div + 1; wire cd = se ? clka : div[1];
  always_ff @(posedge cd or negedge rst_n) if (!rst_n) sr <= '0; else sr <= se ? {sr[2:0], si[0]} : si ^ sr; always_ff @(negedge cd) lk <= sr[3]; assign so = {lk, sr[2:0]}, dv = cd;
  always_ff @(posedge clka) if (we) mem[wa] <= d; always_ff @(posedge clkb) q <= mem[ra];
endmodule
