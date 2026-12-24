module v16(input [15:0] a,b, output logic [15:0] m, output logic hit); always_comb begin hit=0; for (int i=0;i<16;i++) begin m[i]=a[i]&b[i]; if (m[i]) hit=1; end end endmodule
