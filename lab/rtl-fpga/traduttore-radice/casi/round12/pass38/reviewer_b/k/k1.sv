module k1(input clk, input rst_n, en, te, we, input [3:0] be, input [2:0] wa, ra, input [31:0] d, output logic [31:0] q, output logic [7:0] c);
logic l; always_latch if (!clk) l = en | te; wire g = clk & l; logic [3:0][7:0] m [8]; always_ff @(posedge g) begin if (we) for (int i = 0; i < 4; i++) if (be[i]) m[wa][i] <= d[8*i +: 8]; q <= m[ra]; end always_ff @(posedge g or negedge rst_n) if (!rst_n) c <= 0; else c <= c + we;
endmodule
