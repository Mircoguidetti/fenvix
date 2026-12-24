module mm; initial $display("%m"); endmodule
module tb; logic clk=0, rst=0; wire led0, led1, pwr, gnd; y3 dut(.*); bind FDRE mm x(); bind cnt_sub mm x(); bind VCC mm x();
 initial begin $display("%b%b", pwr, gnd); #1 repeat(5) begin #5 clk=1; #1 $display("%b%b %b%b",led0,led1,pwr,gnd); #4 clk=0; end $finish; end endmodule
