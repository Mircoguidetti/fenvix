module tb; reg clk=0,d=1,low=0; always #5 clk=~clk; wire y,r; a u(clk,d,y,r); assign y = low ? 1'b0 : 1'bz;
initial begin repeat(6) begin @(negedge clk); $display("%0t d%b low%b y%b r%b",$time,d,low,y,r); {d,low} = {d,low}+1; #1 $display("%0t y%b",$time,y); end $finish; end endmodule
