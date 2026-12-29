// a small dot-product unit: adder tree on one packed bus, requantisation, saturating counter, threshold
module n1c(input clk,rst,input signed [7:0][7:0] a,input v,input [15:0] mul,input [4:0] sh,input signed [15:0] thr,input [3:0] m,output logic [7:0] q,output logic [15:0] n,output logic hit,done,output logic signed [27:0] acc);
 logic signed [0:0][10:0] t; always_comb t[0]=11'($signed(a[0]))+$signed(a[1])+$signed(a[2])+$signed(a[3])+$signed(a[4])+$signed(a[5])+$signed(a[6])+$signed(a[7]);
 logic signed [44:0] p; wire signed [44:0] r=(p+(45'sd1<<<sh))>>>sh;
 always_ff @(posedge clk) if(rst) begin acc<=0; n<=0; hit<=0; done<=0; end else begin if(v) acc<=acc+$signed(t[0]); if(n==mul && m==4'd9) n<=0; else if(v) n<=n+1; hit<=acc[15:0]==thr && m!=4'd3; done<=n+16'(m)==mul-1; end
 always_ff @(posedge clk) begin p<=acc*$signed({1'b0,mul}); q<=r>127?8'd127:r<-128?8'h80:r[7:0]; end
endmodule
