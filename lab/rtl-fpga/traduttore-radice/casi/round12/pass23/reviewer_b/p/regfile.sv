module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [31:0] x[32]; logic [31:0] z[32]; wire [4:0] ra=a[4:0],wa=b[4:0]; always_ff @(posedge clk) if (wa!=0&&w[0]) x[wa]<=w; assign y= ra==0?0:(ra==wa&&w[0])?w:x[ra]; always_ff @(posedge clk) begin if (w[0]) z[wa]<=w; z[0]<=0; end assign r=ra==0?0:(w[0]&&wa==ra)?w:z[ra];

endmodule
