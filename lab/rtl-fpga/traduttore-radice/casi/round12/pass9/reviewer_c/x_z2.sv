module z2(input clk, rst_n, input [7:0] a, output logic [7:0] q, output logic [31:0] cyc);
 real avg; integer n; string s; logic [7:0] hist[$]; time t0;
 initial begin avg = 0.0; n = 0; s = ""; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 0; cyc <= 0; end else begin q <= a ^ q; cyc <= cyc + 1; end
 // debug only
 always @(posedge clk) begin avg = (avg * n + $itor(a)) / (n + 1); n = n + 1; t0 = $time; s = $sformatf("%0d:%s", a, s.substr(0,3)); if (s == "zz") $display("%s %0.2f %t", s.toupper(), avg, t0); if (hist.size() < 4) hist.push_back(a); else void'(hist.pop_front()); end
endmodule
