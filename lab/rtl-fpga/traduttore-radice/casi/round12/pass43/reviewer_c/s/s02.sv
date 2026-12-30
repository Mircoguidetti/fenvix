module s02(input clk, rst, input [7:0] d, output logic [7:0] q); // gray counter w/ function in reset, casting struct arrays
 typedef struct { logic [7:0] a; logic v; } p_t; p_t p[4]; p_t z;
 always_comb z = '{a: d, v: |d};
 always_ff @(posedge clk) if (rst) p <= '{default: '{a: 8'h0, v: 1'b0}}; else begin p[0] <= z; for (int i=1;i<4;i++) p[i] <= p[i-1]; end
 assign q = p[3].v ? p[3].a : 8'hff; endmodule
