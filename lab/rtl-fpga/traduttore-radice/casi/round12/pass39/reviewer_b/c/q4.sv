module t(input logic clk, input logic [31:0] d, output logic [31:0] q);
 localparam N=128; logic [N*32-1:0] p; assign p[31:0]=d;
 always_ff @(posedge clk) begin p[N*32-1:32] <= p[(N-1)*32-1:0]; end
 assign q = p[N*32-1 -: 32]; endmodule
