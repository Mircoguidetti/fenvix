module t(input clk, input [31:0] a, input [2:0] f3, input st, input [31:0] wd, input [1:0] sel, output logic [31:0] rd, output logic mis, output logic [31:0] lfsr);
  logic [3:0][7:0] m [0:63]; logic [31:0] w; logic [1:0] o; logic [2:0] f; logic [3:0] be;
  always_comb begin unique casez (f3) 3'b?00: be = 4'b1 << a[1:0]; 3'b?01: be = 4'b11 << {a[1], 1'b0}; default: be = '1; endcase mis = f3[1:0] == 1 && a[0] || f3[1:0] == 2 && a[1:0] != 0; end
  always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) if (st && be[i] && !mis && a[31:8] == 24'h800010) m[a[7:2]][i] <= f3[1] ? wd[8*i+:8] : f3[0] ? wd[8*(i%2)+:8] : wd[7:0]; w <= m[a[7:2]]; o <= a[1:0]; f <= f3; end
  wire [7:0] b = w[8*o +: 8]; wire [15:0] h = w[16*o[1] +: 16];
  always_comb case (f) 0: rd = 32'(signed'(b)); 1: rd = {{16{h[15]}}, h}; 2: rd = w; 4: rd = b; 5: rd = h; default: rd = 'x; endcase
  initial lfsr = 32'hACE1; always @(posedge clk) if (sel == 2'd3) lfsr <= {lfsr[30:0], lfsr[31] ^ lfsr[21] ^ lfsr[1] ^ lfsr[0]}; else if (sel[1]) lfsr <= {lfsr[7:0], lfsr[31:8]} + a;
endmodule
