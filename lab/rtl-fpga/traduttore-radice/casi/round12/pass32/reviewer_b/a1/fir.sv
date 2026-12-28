module fir #(parameter int T=8, W=10, parameter logic signed [T-1:0][7:0] C = '{8'sd3,-8'sd5,8'sd17,8'sd60,8'sd60,8'sd17,-8'sd5,8'sd3})(input clk, rst, vld, input signed [W-1:0] x, output logic signed [W+8+$clog2(T)-1:0] y, output logic signed [W-1:0] ysat, output logic ov);
  logic signed [W-1:0] dl [T]; logic signed [W+7:0] p [T];
  always_ff @(posedge clk) if(rst) dl<='{default:'0}; else if(vld) begin dl[0]<=x; for(int i=1;i<T;i++) dl[i]<=dl[i-1]; end
  always_ff @(posedge clk) for(int i=0;i<T;i++) p[i]<=dl[i]*$signed(C[i]);
  logic signed [W+8+$clog2(T)-1:0] s; always_comb begin s='0; foreach(p[i]) s+=p[i]; end
  always_ff @(posedge clk) begin y<=s; ov<=0; if((s>>>7) > 2**(W-1)-1) begin ysat<=2**(W-1)-1; ov<=1; end else if((s>>>7) < -(2**(W-1))) begin ysat<=-(2**(W-1)); ov<=1; end else ysat<=W'(s>>>7); end
endmodule
