module t(input clk, input [7:0] a, output logic [15:0] y); typedef struct packed {logic [3:0] a,b; logic [7:0] c;} s; s q; always_ff @(posedge clk) q <= '{c:a, default:'1}; assign y = q; endmodule
