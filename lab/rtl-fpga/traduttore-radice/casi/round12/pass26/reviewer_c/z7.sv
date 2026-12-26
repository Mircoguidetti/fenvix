module z7(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
parameter D = 4; logic [7:0] m [0:D-1]; reg [1:0] w, rp; reg [2:0] cnt; wire pu = a[7] & (cnt != D), po = b[7] & (cnt != 0); always @(posedge clk) begin if (pu) begin m[w] <= a; w <= w + 1'b1; end if (po) rp <= rp + 1'b1; cnt <= cnt + pu - po; end assign q = m[rp]; assign r = cnt; assign s = {pu, po, w, rp};
endmodule
