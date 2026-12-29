module k2(input clk, rst, input req, ack, input [7:0] d, output logic [7:0] q, output logic busy, output logic [3:0] e);
 always_ff @(posedge clk) if (rst) begin busy<=0; q<=0; e<=0; end else begin if (req&&!busy) begin busy<=1; q<=d; end else if (ack) busy<=0; if (busy&&req) e<=e+1; end
 property p; @(posedge clk) disable iff (rst) req && !busy |-> ##1 busy; endproperty a1: assert property(p) else $error("x"); c1: cover property (@(posedge clk) busy ##1 !busy); as: assume property (@(posedge clk) disable iff (rst) !(ack && !busy)); 
 always_comb assert final (e<=15); `ifndef SYNTHESIS
 initial begin assert (1) else $fatal(1,"bad"); $display("hi %m"); end
 always @(posedge clk) if (!rst && q==8'hff) $display("q %h", q);
 `endif
endmodule
