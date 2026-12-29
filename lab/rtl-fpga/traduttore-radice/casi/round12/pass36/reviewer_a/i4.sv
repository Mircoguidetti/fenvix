// divider iterative, sqrt, booth, csa
module i4(input logic clk, rst_n, st, input logic [15:0] n, d, output logic [15:0] q, r, output logic bz, input logic signed [15:0] x, y, output logic signed [31:0] pb, output logic [31:0] cs, input logic [31:0] u,v,w);
 logic [4:0] c; logic [31:0] ac; logic [16:0] df; assign df={1'b0,ac[31:15]}-{1'b0,d}; 
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c<=0; ac<=0; bz<=0; q<=0; r<=0; end else if (st&&!bz) begin ac<={16'b0,n}; c<=16; bz<=1; end else if (bz) begin if (c==0) begin bz<=0; q<=ac[15:0]; r<=ac[31:16]; end else begin ac<= df[16]?{ac[30:0],1'b0}:{df[15:0],ac[14:0],1'b1}; c<=c-1; end end
 always_comb begin logic signed [31:0] t; t=0; for (int i=0;i<8;i++) begin logic [2:0] b; b = i==0 ? {y[1:0],1'b0} : y[2*i+1 -: 3]; case (b) 1,2: t+=32'(x)<<<(2*i); 3: t+=32'(x)<<<(2*i+1); 4: t-=32'(x)<<<(2*i+1); 5,6: t-=32'(x)<<<(2*i); default:; endcase end pb=t; end
 wire [31:0] s0=u^v^w, c0=((u&v)|(v&w)|(u&w))<<1; assign cs=s0+c0; endmodule
