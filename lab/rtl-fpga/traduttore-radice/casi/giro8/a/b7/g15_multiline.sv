module g15_multiline(input clk, input signed [3:0] i,
  input [15:0] v, output reg [7:0] q);
always @(posedge clk)
  q <= v
     [ i
       + 1
     ]
     + ( i
         ? v[3:0]
         : i );
endmodule
