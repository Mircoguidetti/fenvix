module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
logic [95:0] m [4]; // in a next state wire
logic [95:0] n [4];
always_comb begin n = m; if (we) n[n[h][1:0]] = d; else for (int i = 0; i < 2; i++) n[n[i][1:0]] = d + 96'(i); q = n[h]; end
always_ff @(posedge clk) m <= n;
endmodule
