module tb; reg clk = 0; reg [7:0] in = 1; wire [7:0] y, z; integer i = 0; eq dut(.*); always #5 clk = ~clk;
always @(posedge clk) begin $display("%0t %h %h", $time, y, z); in <= in + 3; i = i + 1; if (i > 40) $finish; end
always @(y) $display("%0t y %h", $time, y);
endmodule
