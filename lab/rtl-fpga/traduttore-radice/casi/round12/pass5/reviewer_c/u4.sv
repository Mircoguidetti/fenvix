module u4(input clk, input [3:0] x, z, input [7:0] a, output logic [15:0] y);
  logic [3:0][3:0] t; logic [1:0] p;
  always_ff @(posedge clk) begin
    t[x[1:0]] <= a[3:0]; 
    if (z[0]) t[z[2:1]][x[3:2]] <= a[4]; else t[1] <= t[2];
    case (z) 4'd3: t <= '0; 4'd4, 4'd5: t[3:2] <= a; default: ; endcase
    p <= p + 1; if (p == 2) t[p] <= t[p - 1] + 4'd1;
  end
  assign y = t;
endmodule
