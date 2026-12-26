module d7(input clka, clkb, input [7:0] d, output logic [7:0] q, r, s);
  wire [1:0] ck = {clkb, clka}; always_ff @(posedge ck[0]) q <= d; always_ff @(posedge ck[1]) r <= q; always_ff @(posedge |ck[0:0]) s <= r;
endmodule
