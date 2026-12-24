module tb; parameter RTL = 0; reg clk=0; wire [7:0] q;
generate if (RTL) begin : g pkw d(clk,q); end else begin : m reg [7:0] r = pw::WID; always @(posedge clk) r <= r + 1; assign q = r; end endgenerate
initial begin repeat(3) begin #5 clk=1; #5 clk=0; end $display("wid %0d q %0d",pw::WID,q); $finish; end endmodule
