module k4(input logic clk, input logic [3:0] w, input logic [4:0] a, r, input logic [31:0] d, output logic [31:0] q, output logic p); (* ram_style="block" *) reg [31:0] m [0:31]; reg [4:0] rr; genvar g; generate for (g=0; g<4; g=g+1) begin : b always @(posedge clk) if (w[g]) m[a][g*8+7:g*8] <= d[g*8+7:g*8]; end endgenerate always @(posedge clk) rr <= r; assign q = m[rr]; assign p = ^q;
endmodule
