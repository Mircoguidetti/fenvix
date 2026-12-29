package cfg; parameter int N=4, W=8, AW=20;
 typedef struct packed { logic v; logic signed [W-1:0] d; } flit_t;
 function automatic logic signed [W-1:0] sat(input logic signed [AW-1:0] x, input logic [3:0] sh);
  logic signed [AW:0] r; r = (AW+1)'(x) + ((sh==0) ? (AW+1)'(0) : ((AW+1)'(1) <<< (sh-1))); r = r >>> sh;
  if (r > 127) return 8'sd127; else if (r < -128) return -8'sd128; else return r[W-1:0];
 endfunction
endpackage
module pe import cfg::*; (input logic clk, rst_n, load, input flit_t a_in, input logic signed [AW-1:0] p_in, input logic signed [W-1:0] w_in, output flit_t a_out, output logic signed [AW-1:0] p_out, output logic signed [W-1:0] w_out);
 logic signed [W-1:0] w;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w<='0; a_out<='0; p_out<='0; end else begin
  if (load) w <= w_in; a_out <= a_in; if (a_in.v) p_out <= p_in + AW'(a_in.d * w); end
 assign w_out = w;
endmodule
module pe_top import cfg::*; (input logic clk, rst_n, load, input flit_t [N-1:0] a, input logic signed [N-1:0][W-1:0] wi, input logic [3:0] sh, output logic signed [N-1:0][W-1:0] y, output logic [N-1:0] vo);
 flit_t [N-1:0][N:0] ah; logic signed [N:0][N-1:0][AW-1:0] pv; logic signed [N:0][N-1:0][W-1:0] wv;
 assign pv[0] = '0; assign wv[0] = wi;
 for (genvar r=0;r<N;r++) begin : R assign ah[r][0]=a[r];
  for (genvar c=0;c<N;c++) begin : C
   pe u(.clk,.rst_n,.load,.a_in(ah[r][c]),.p_in(pv[r][c]),.w_in(wv[r][c]),.a_out(ah[r][c+1]),.p_out(pv[r+1][c]),.w_out(wv[r+1][c]));
  end assign vo[r]=ah[r][N].v; end
 for (genvar c=0;c<N;c++) assign y[c]=sat(pv[N][c], sh);
endmodule
