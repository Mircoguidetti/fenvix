module t(input [7:0] d, output reg [7:0] q);
  wire [5:0] en = 6'h2a;
  genvar i; for (i = 0; i < 4; i++) begin : g always_comb if (en[2*i +: 2] == 2'd2) q[2*i +: 2] = d[2*i +: 2]; else q[2*i +: 2] = 0; end
endmodule
