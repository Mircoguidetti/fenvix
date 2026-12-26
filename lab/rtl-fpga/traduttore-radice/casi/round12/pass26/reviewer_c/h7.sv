module h7(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] m [4]; initial begin m[0] = 1; for (int i = 1; i < 4; i++) m[i] = m[i-1] << 1; end always_ff @(posedge clk) begin m[0] <= m[3]; for (int i = 1; i < 4; i++) m[i] <= m[i-1]; end
assign q = m[0]; assign r = m[a[1:0]]; localparam logic [7:0] T [4] = '{9, 8, 7, 6}; assign s = T[b[1:0]];
endmodule
