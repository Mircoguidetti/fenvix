module h2(input clk, input rst_n, input en, input [15:0] d, input le, output logic [15:0] c, output logic hit, output logic [15:0] s, output logic [3:0] lq);
 logic [3:0] a,b; always_latch if(le) begin a=d[3:0]; end always_latch if(!le) b=a; assign lq=b;
 always_ff @(posedge clk) if(!rst_n) begin c<=0; hit<=0; s<=0; end else begin c<=c+16'd1; hit<=0; if(c==16'd40000) begin hit<=1; s<=s-d; end end
endmodule
