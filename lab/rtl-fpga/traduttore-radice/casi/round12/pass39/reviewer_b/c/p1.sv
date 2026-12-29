module t(input logic clk, input logic [31:0] d, input logic v, output logic [31:0] q, output logic vo);
 localparam N=128; logic [N*32-1:0] p; logic [N:0] vl; assign p[31:0]=d; assign vl[0]=v;
 always_ff @(posedge clk) begin p[N*32-1:32] <= p[(N-1)*32-1:0]; vl[N:1] <= vl[N-1:0]; end
 assign q = p[N*32-1 -: 32]; assign vo=vl[N]; endmodule