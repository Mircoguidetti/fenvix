module case_62000002(input clk, e, input [7:0] a, b, input [3:0] c, output logic [15:0] t, u, output [7:0] y);

  always @* begin : P2
    
    u[15:0] = 16'(a)*b; for (int i20399 = 0; i20399 < 16; i20399++) begin u[8:4] = t[c[1:0]*4 +: 4]; end
  end
  always @* begin : P1
    
    t[15:8] = 16'(a)*b; t[14:8] = ~a; t[10:9] = u; t[13:10] = t[c[3:0]];
  end
  always_comb begin : P0
    integer i00335; logic [7:0] g0;
    t[7:0] = a+b; i00335 = 0; g0 = a ^ b; while (i00335 < 8) begin t[0+(i00335+1)%8] = u; t[7:0] = 16'(a)*b; t[0+(i00335+0)%8] = t[4*i00335%4 +: 4]; i00335 = i00335 + 1; end for (int i0039 = 0; i0039 < 8; i0039++) begin if (b[i0039%8]) begin t[0+(i0039+0)%8] = (~a ^ u[4*i0039%4 +: 4]); t[0+(i0039+2)%8] = ((16'(a)*b | e) & (16'(a)*b ^ 16'(a)*b)); end else begin t[7:0] = t; end t[2:0] = (c[3:0] & (|u[15:8])); t[6:0] = ((16'(a)*b - c) & c[3:0]); end
  end
  assign y = t[8:5] ^ u[11:4];
endmodule
