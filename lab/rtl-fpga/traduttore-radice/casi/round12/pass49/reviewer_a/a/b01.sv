//TOP t
// MAC array via arrays of instances + interface + packed struct pipeline
package pk; typedef struct packed {logic v; logic signed [7:0] a; logic signed [7:0] w;} pe_t; typedef enum logic [1:0] {RELU, SAT, PASS} act_e;
function automatic logic signed [7:0] sat(input logic signed [19:0] x, input int sh); logic signed [19:0] r; r = (x + (20'sd1 <<< (sh-1))) >>> sh; return r > 127 ? 8'sd127 : r < -128 ? -8'sd128 : r[7:0]; endfunction endpackage
interface lane_if #(parameter N=4) (input clk); logic [N-1:0] v; logic signed [N-1:0][7:0] d; modport s(input v, d); modport m(output v, d); endinterface
module pe import pk::*; (input clk, rst_n, clr, input pe_t i, output pe_t o, input signed [19:0] pi, output logic signed [19:0] po);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o <= '0; po <= '0; end else begin o <= i; if (clr) po <= '0; else if (i.v) po <= pi + i.a * i.w; end endmodule
module t import pk::*; (input clk, rst_n, clr, input [3:0] v, input signed [3:0][7:0] a, input signed [7:0] w [4], input [2:0] sh, input act_e act, output logic signed [7:0] y [4], output logic [3:0] yo);
 pe_t p [4][5]; logic signed [19:0] s [5][4]; lane_if #(4) l(clk); 
 for (genvar r = 0; r < 4; r++) begin : R assign p[r][0] = '{v: v[r], a: a[r], w: w[r]};
  for (genvar c = 0; c < 4; c++) begin : C if (r == 0) assign s[0][c] = '0; pe u(.clk, .rst_n, .clr, .i(p[r][c]), .o(p[r][c+1]), .pi(s[r][c]), .po(s[r+1][c])); end end
 always_comb for (int c = 0; c < 4; c++) begin l.v[c] = p[3][c+1].v; unique case (act) RELU: l.d[c] = s[4][c] < 0 ? '0 : sat(s[4][c], int'(sh) + 1); SAT: l.d[c] = sat(s[4][c], int'(sh) + 1); default: l.d[c] = s[4][c][7:0]; endcase end
 always_ff @(posedge clk) begin yo <= l.v; foreach (y[k]) y[k] <= l.d[k]; end
endmodule
