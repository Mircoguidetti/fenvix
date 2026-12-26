//C clk=2 rst_n
module asrt(input clk, rst_n, input v, r, input [7:0] d, output logic [7:0] q, output logic [3:0] n); 
 property p; @(posedge clk) disable iff (!rst_n) v && !r |=> v && $stable(d); endproperty a1: assert property (p) else $error("x"); c1: cover property (@(posedge clk) v ##1 r); 
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 0; n <= 0; end else begin a2: assert ($onehot0({v, r}) || d != 0) else $display("m"); if (v & r) q <= d; if ($countones(d) > 4) n <= n + 4'($countones(d)); end endmodule
