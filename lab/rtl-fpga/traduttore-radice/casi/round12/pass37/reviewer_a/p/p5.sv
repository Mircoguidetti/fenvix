module p5(input logic [63:0] a, b, input logic [16:1] v, output logic [1:0] y, output logic z); assign y = v[(a[15:0]*b[15:0])%15+1 +:2]; assign z = v[(a>>60)]; endmodule
