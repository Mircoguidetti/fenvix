
module t28(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
typedef struct packed {logic v; logic [6:0] d;} p_t; p_t [3:0] r; logic [31:0] w; always_ff @(posedge clk) if (rst) begin r <= '0; w <= 0; end else begin if (c) r[n[1:0]] <= '{v: 1, d: s}; if (n[2]) r[i[1:0]].v <= 0; if (c) w[n[1:0]*8 +: 8] <= {1'b1, s[6:0]}; if (n[2]) w[i[1:0]*8 + 7] <= 0; end assign y = r[1:0] ^ r[3:2]; assign e = w[15:0] ^ w[31:16];
endmodule
