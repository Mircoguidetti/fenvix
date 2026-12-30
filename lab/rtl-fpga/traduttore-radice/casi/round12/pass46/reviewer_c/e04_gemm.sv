// tile controller with 4 nested counters and address generation, 256-lane masks from the length
module e04 #(parameter L = 256) (input logic clk, rst_n, start, stall, input logic [11:0] m, n, k, input logic [31:0] base, output logic busy, v, output logic [31:0] ad, output logic [L-1:0] mask, output logic [2:0] st_o);
  typedef enum logic [2:0] {S0 = 3'b001, S1 = 3'b010, S2 = 3'b100} st_t; st_t s; logic [3:0][11:0] c; logic [3:0][11:0] lim; logic [3:0] w; logic [31:0] acc [4];
  always_comb begin lim[0] = (k + 12'd255) >> 8; lim[1] = n; lim[2] = (m + 63) / 64; lim[3] = 12'd2; w[0] = c[0] + 1 == lim[0]; for (int i = 1; i < 4; i++) w[i] = w[i-1] && c[i] + 1 >= lim[i]; end
  localparam logic [3:0][31:0] ST = {32'd65536, 32'd4096, 32'd256, 32'd32};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= S0; c <= '0; acc <= '{default: '0}; end else unique case (1'b1)
    s[0]: if (start) begin s <= S1; c <= '0; for (int i = 0; i < 4; i++) acc[i] <= base; end
    s[1]: if (!stall) begin for (int i = 0; i < 4; i++) if (i == 0 || w[i-1]) begin c[i] <= w[i] ? '0 : c[i] + 1'b1; acc[i] <= acc[i] + ST[i]; for (int j = 0; j < i; j++) acc[j] <= acc[i] + ST[i]; end if (w[3]) s <= S2; end
    s[2]: s <= S0;
  endcase
  always_comb begin for (int i = 0; i < L; i++) mask[i] = !w[0] || i < (k[7:0] == 0 ? 256 : int'(k[7:0])); mask &= {L{v}}; end
  assign busy = !s[0], v = s[1] & !stall, ad = acc[0], st_o = s;
endmodule
