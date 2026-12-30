module n25(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [31:0] x; always_ff @(posedge clk or negedge rst_n) if (!rst_n) x <= 32'hdeadbeef; else x <= {x[30:0], ^(x & 32'h80200003)}; assign q = x[15 -: 16]; assign o = {x[0 +: 4], x[31 -: 12]};
endmodule
