module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [31:0] v; initial begin v=0; for(int k=0;k<32;k+=3) v[k]=1; v[7:4]=4'hc; end always_ff @(posedge clk) v<={v[30:0],v[31]}; assign y=v; logic [31:0] u; initial begin u=32'b01001001001001001001001001001001; u=(u&~32'hf0)|32'hc0; end always_ff @(posedge clk) u<={u[30:0],u[31]}; assign r=u;

endmodule
