module p4(input clk, input rst, input [255:0] d, input [4:0] s, input [3:0] m, output logic [255:0] q, output logic [31:0] o, output logic signed [31:0] dot);
logic [7:0][31:0] w; assign w = d; logic [7:0][3:0][7:0] b; assign b = d;
always_ff @(posedge clk) begin for (int i=0;i<8;i++) for (int j=0;j<4;j++) if (m[j]) q[(i*4+j)*8+:8] <= b[7-i][3-j]; if (rst) q[127:0] <= '0; end
assign o = w[s[4:2]] >> {s[1:0],3'b0};
always_comb begin dot = '0; for (int i=0;i<32;i+=2) dot += $signed(d[i*8+:8]) * $signed(d[i*8+8+:8]); end
endmodule
