module fft_bf #(parameter W=16)(input clk, input signed [W-1:0] ar,ai,br,bi,wr,wi, output logic signed [W:0] xr,xi,yr,yi, output logic signed [W-1:0] rnd);
 logic signed [2*W:0] pr,pi; logic signed [W-1:0] a1,a2; always_ff @(posedge clk) begin pr<=br*wr-bi*wi; pi<=br*wi+bi*wr; a1<=ar;a2<=ai; xr<=a1+(pr>>>(W-1)); xi<=a2+(pi>>>(W-1)); yr<=a1-(pr>>>(W-1)); yi<=a2-(pi>>>(W-1)); rnd<=(pr+(1<<<(W-2)))>>>(W-1); end
endmodule
