//T d_sva
module d_sva(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c<=0; else c<=c+a; assign y=c; assign z=0; assert property (@(posedge clk) disable iff (!rst_n) s |=> c != 8'h1 || 1); cover property (@(posedge clk) s); assume property (@(posedge clk) s || !s);
endmodule
