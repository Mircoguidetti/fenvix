module z1(input clk, rst_n, input [7:0] a, input [1:0] s, output logic [7:0] q, output logic [7:0] err);
 string nm; real k; initial begin nm = "abc"; k = 1.5; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 0; err <= 0; end else begin q <= a ^ q; if (q == a) begin err <= err + 1; $display("%s %f %t %m %d", nm, k, $time, q); end end
 final $display("end %d", err);
 cover property (@(posedge clk) a == 3); 
 chk: assert property (@(posedge clk) disable iff (!rst_n) s == 1 |=> 1) else $fatal(1, "x");
endmodule
