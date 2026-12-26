module divs #(parameter W=9)(input clk, input rst, input start, input sgn, input signed [W-1:0] a, input signed [W-1:0] b, output logic signed [W-1:0] q, output logic signed [W-1:0] r, output logic done, output logic busy);
 logic [W:0] rem; logic [W-1:0] quo, dv; logic nq, nr; logic [$clog2(W+1)-1:0] n;
 wire [W:0] sh = {rem[W-1:0], quo[W-1]}; wire [W:0] df = sh - {1'b0,dv};
 always_ff @(posedge clk) if(rst) begin busy<=0; done<=0; n<='0; rem<='0; quo<='0; dv<='0; nq<=0; nr<=0; end else begin done<=0;
  if(start && !busy) begin busy<=1; n<=W; rem<='0; quo<= (sgn && a<0)? -a : a; dv<= (sgn && b<0)? -b : b; nq<= sgn & (a[W-1]^b[W-1]) & (b!=0); nr<= sgn & a[W-1]; end
  else if(busy) begin if(n==0) begin busy<=0; done<=1; end else begin n<=n-1; if(!df[W]) begin rem<=df; quo<={quo[W-2:0],1'b1}; end else begin rem<=sh; quo<={quo[W-2:0],1'b0}; end end end end
 assign q = nq ? -$signed(quo) : $signed(quo); assign r = nr ? -$signed(rem[W-1:0]) : $signed(rem[W-1:0]);
endmodule
