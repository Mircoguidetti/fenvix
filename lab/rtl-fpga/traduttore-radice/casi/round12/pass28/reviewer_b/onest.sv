module tb; reg clk=0; wire [31:0] o1; wire [7:0] o2; wire [15:0] o3,q; ones u(clk,8'd0,o1,o2,o3,q); initial begin #1 $display("%h %h %h",o1,o2,o3); end endmodule
