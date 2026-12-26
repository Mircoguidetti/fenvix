module k4(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
logic [7:0] c; logic l; always_latch if (en) l = f;
property p; @(posedge clk) disable iff (l) a[0] |-> a[1]; endproperty
assert property (p) c <= c + 1; else r <= r + 1;
assign q = c;
endmodule
