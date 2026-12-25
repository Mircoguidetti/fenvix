module tb; reg clk=0,cs_n=1,busy=0,load=1; reg [7:0] d=8'h35; always #5 clk=~clk; wire miso; pullup(miso);
spi dut(clk,cs_n,busy,d,load,miso);
initial begin @(negedge clk); $display("%0t idle miso %b",$time,miso); load=0; cs_n=0; #1 repeat(4) begin $display("%0t sel miso %b",$time,miso); @(negedge clk); #1; end
busy=1; #1 $display("%0t busy miso %b",$time,miso); busy=0; cs_n=1; #1 $display("%0t idle miso %b",$time,miso); $finish; end endmodule
