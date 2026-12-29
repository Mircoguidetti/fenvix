package cfg_pkg; parameter int N=4; parameter int W=8; typedef struct packed {logic valid; logic last; logic signed [W-1:0] d;} beat_t;
 function automatic logic signed [31:0] sat(input logic signed [39:0] x); if (x > 40'sh7fffffff) return 32'sh7fffffff; else if (x < -40'sh80000000) return -32'sh80000000; else return x[31:0]; endfunction endpackage
module pe import cfg_pkg::*; (input logic clk, rst_n, en, clr, input beat_t a_i, input beat_t w_i, output beat_t a_o, w_o, output logic signed [31:0] acc);
 logic signed [15:0] p; logic pv; logic signed [39:0] s;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a_o <= '0; w_o <= '0; p<='0; pv<=0; acc<='0; end else if (en) begin a_o <= a_i; w_o <= w_i; p <= a_i.d * w_i.d; pv <= a_i.valid & w_i.valid; if (clr) acc <= '0; else if (pv) acc <= sat(s); end
 assign s = 40'(acc) + 40'(p);
endmodule
module sys_arr import cfg_pkg::*; (input logic clk, rst_n, en, clr, input beat_t [N-1:0] a, w, input logic [3:0] sel, output logic signed [31:0] y, output beat_t [N-1:0] ao);
 beat_t h [N][N+1]; beat_t v [N+1][N]; logic signed [31:0] acc [N][N];
 for (genvar i=0;i<N;i++) begin : r assign h[i][0]=a[i]; assign v[0][i]=w[i]; assign ao[i]=h[i][N];
  for (genvar j=0;j<N;j++) begin : c pe u(.clk,.rst_n,.en,.clr,.a_i(h[i][j]),.w_i(v[i][j]),.a_o(h[i][j+1]),.w_o(v[i+1][j]),.acc(acc[i][j])); end end
 assign y = acc[sel[3:2]][sel[1:0]];
endmodule
