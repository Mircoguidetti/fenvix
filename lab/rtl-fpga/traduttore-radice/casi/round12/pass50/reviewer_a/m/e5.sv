// carry save multiplier signed booth radix 4, generated, with final adder and pipeline enable; plus divider iterative
module t(input clk, rst, st, input signed [15:0] a, b, output logic signed [31:0] p, output logic [15:0] q, r, output logic busy);
 logic [7:0][31:0] pp; logic [31:0] s [9], c [9]; for (genvar i=0;i<8;i++) begin : g wire [2:0] z = {b[2*i+1],b[2*i], i==0 ? 1'b0 : b[(i>0?2*i-1:0)]}; logic signed [31:0] m; always_comb unique case (z) 0,7: m=0; 1,2: m=a; 3: m=2*a; 4: m=-2*a; default: m=-a; endcase assign pp[i]=m<<(2*i);
  assign s[i+1]=s[i]^c[i]^pp[i], c[i+1]={(s[i]&c[i])|(s[i]&pp[i])|(c[i]&pp[i])}<<1; end assign s[0]=0,c[0]=0;
 always_ff @(posedge clk) p<=s[8]+c[8];
 logic [15:0] n, d; logic [4:0] k; wire [16:0] t_={r,n[15]}-{1'b0,d}; always_ff @(posedge clk) if (rst) begin busy<=0; k<=0; end else if (st&!busy) begin busy<=1; k<=16; r<=0; q<=0; n<=a; d<=b; end else if (busy) begin n<=n<<1; r <= t_[16] ? {r[14:0],n[15]} : t_[15:0]; q<={q[14:0],~t_[16]}; k<=k-1; busy<=k!=1; end
endmodule
