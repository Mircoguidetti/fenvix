// softmax-ish LUT + interpolation + leading one, saturating counters 2D, stats
module e4(input clk,rst,input signed [11:0] x,input v,output logic [15:0] y,output logic [3:0][3:0] h,output logic sat);
 localparam logic [15:0] T[17]='{16'd1,16'd2,16'd5,16'd12,16'd33,16'd89,16'd240,16'd650,16'd1500,16'd2600,16'd3400,16'd3800,16'd4000,16'd4070,16'd4090,16'd4095,16'd4096};
 logic [3:0] ix; logic [7:0] fr; logic [15:0] a,b; logic v1; assign ix=x[11:8]^4'h8;
 always_ff @(posedge clk) begin a<=T[ix]; b<=T[ix+5'd1]; fr<=x[7:0]; v1<=v&~rst; if(v1) y<=a+16'(((b-a)*fr+24'd128)>>8); end
 always_ff @(posedge clk) if(rst) begin h<='0; sat<=0; end else if(v1) begin if(h[y[1:0]]!='1) h[y[1:0]]<=h[y[1:0]]+1; else sat<=1; end
endmodule
