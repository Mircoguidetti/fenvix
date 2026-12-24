module case_62000004(input clk, e, input [7:0] a, b, input [3:0] c, output logic [15:0] t, u, output [7:0] y);

  always_ff @(posedge clk) begin : P2
    integer i20162;
    for (i20162 = 7; i20162 >= 0; i20162 = i20162 - 1) begin u[7:7] <= t[14:14]; if (c[0]) begin u[7:0] <= e; end else begin u[0+c[2:0]] <= (|t[15:8]); end end
  end
  always_ff @(posedge clk) begin : P3
    
    u[14:14] <= (^u[7:0]);
  end
  always_comb begin : P0
    
    t[7:0] = a; t[7:1] = t[14]; t[7:6] = u[0];
  end
  always @* begin : P1
    integer i10743; logic [7:0] g1;
    t[15:8] = c; i10743 = 0; g1 = a ^ b; while (i10743 < 2) begin t[15:8] = ((|t[15:8]) + t[8:3]); t[13:12] = e; i10743 = i10743 + 1; end t[15:8] = u[15:7]; t[15:8] = (16'(a)*b + (~a + {b,a}));
  end
  assign y = t[8:5] ^ u[11:4];
endmodule
