module tb;
  logic clk=0, ck2=0; logic [7:0] d=8'h7d; wire [7:0] q; k2 u(.*);
  initial begin #1; repeat (3) begin clk=1; #1 ck2=1; #1 clk=0; #1 ck2=0; #1; $display("t=%0t l=%b q=%h", $time, u.l, q); end $finish; end
endmodule
