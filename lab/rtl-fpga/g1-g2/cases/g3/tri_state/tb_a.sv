module tb; reg clk=0,oe=0,sel=0,d=1; always #5 clk=~clk; wire y; pullup(y); a u(clk,oe,sel,d,y);
initial begin repeat(8) begin @(negedge clk); {sel,oe,d}={sel,oe,d}+1; #1 $display("%0t sel%b oe%b d%b y %b",$time,sel,oe,d,y); end $finish; end endmodule
