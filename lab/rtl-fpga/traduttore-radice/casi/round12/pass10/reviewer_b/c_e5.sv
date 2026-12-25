module e5(input clk, rst, input [15:0] d, input v, output logic [15:0] mn, mx, md, output logic [19:0] sm); // median of 5, sliding
 logic [15:0] w [5]; always_ff @(posedge clk) if (rst) w <= '{default:'0}; else if (v) w <= '{d, w[0], w[1], w[2], w[3]};
 always_comb begin automatic logic [15:0] s [5] = w; automatic logic [15:0] t; for (int i=0;i<4;i++) for (int j=0;j<4-i;j++) if (s[j]>s[j+1]) begin t=s[j]; s[j]=s[j+1]; s[j+1]=t; end mn=s[0]; md=s[2]; mx=s[4]; sm='0; foreach (s[k]) sm+=20'(s[k]); end endmodule
