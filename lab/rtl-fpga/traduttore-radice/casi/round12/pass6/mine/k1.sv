module k1(input clk, input [1:0] i2u, input [2:0] i3u, input [4:0] i5u, input signed [5:0] i6s, input [8:0] i9u, input [11:0] i12u, output reg q3);
  reg signed [5:0] m [0:3]; localparam [4:0] PU = 21;
  always @(posedge clk) begin m[i2u] <= i6s;
    case ($signed($signed((m[3] | i5u)))) byte'(i9u): q3 <= ((m[2] << 7) < ((m[2] > i2u) ~^ ((i3u) & (-8)))); signed'(+(i2u)), PU: q3 <= i12u[3]; default: q3 <= &(i6s); endcase
  end
endmodule
