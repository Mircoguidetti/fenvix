module c5(input clk, rst_n, input [15:0] x, output logic [15:0] y, output logic [7:0] c, output logic e, output logic [7:0] dcnt);
 // two divided clocks + ripple vector + crossing readers
 logic [3:0] rp; for (genvar i=0;i<4;i++) begin wire k = i==0 ? clk : ~rp[(i+3)%4]; always_ff @(posedge k or negedge rst_n) if (!rst_n) rp[i] <= 0; else rp[i] <= ~rp[i]; end
 always_ff @(posedge rp[1]) y[7:0] <= x[7:0] + y[15:8]; always_ff @(posedge clk) y[15:8] <= x[15:8] ^ {4'b0, rp};
 always_ff @(negedge rp[2] or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1; assign e = c[0] ^ rp[3];
 always_ff @(posedge clk) dcnt <= {dcnt[6:0], $past(rp[0])} + 8'($rose(rp[1]));
endmodule
