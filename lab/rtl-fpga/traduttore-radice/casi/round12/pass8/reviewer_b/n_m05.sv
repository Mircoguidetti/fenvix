module t(input clk, input [31:0] in, output o, output o2, output logic [1:0] o3);
  logic [64:0] a='0, b='0; logic c=0; assign o = 1'((a+b)>>64)^c;
  logic [96:0] d='0,e='0; assign o2 = 1'((d-e)>>96) & ~c; 
  logic [65:0] f='0,g='0; assign o3 = 2'((f*g)>>64) ^ {c,~c};
  always @(posedge clk) begin a<={in[0],32'b0,in}; b<={in[1],32'b0,~in}; c<=in[2]; d<={in[3],64'b0,in}; e<={in[4],in,in,~in}; f<={in[6:5],in,in}; g<={2'b1,~in,in}; end
endmodule
