module x12(input clk, rst, input [7:0] a, b, output logic [7:0] q, r, s);
always_ff @(posedge clk or negedge rst) if (!rst) q <= 5; else q <= q + a; 
always_ff @(posedge rst) r <= q; assign s = r + {8{rst}};
endmodule
