// a counter that goes far, with its clock gated, as in every chip
module cg(input clk, input en, output gck); logic q; always_latch if(!clk) q<=en; assign gck=clk&q; endmodule
module h1(input clk, input rst_n, input en, input [15:0] d, output logic [15:0] c, output logic hit, output logic [15:0] s);
 wire g; cg u(.clk,.en,.gck(g)); always_ff @(posedge g or negedge rst_n) if(!rst_n) begin c<=0; hit<=0; s<=0; end else begin c<=c+16'd1; hit<=0; if(c==16'd40000) begin hit<=1; s<=s-d; end end
endmodule
