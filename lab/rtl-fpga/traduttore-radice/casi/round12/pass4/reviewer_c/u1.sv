// automatic local array in a clocked block, partly written
module u1(input clk, input [1:0] i, input [7:0] a,b, output logic [7:0] q, output logic [7:0] q2);
  always_ff @(posedge clk) begin
    automatic logic [7:0] t [4]; 
    t[0] = a; t[1] = b; 
    q <= t[i];
  end
  always_ff @(posedge clk) begin : n
    logic [7:0] s [4];
    s[0] = a; s[1] = b; s[3]=a^b;
    q2 <= s[i];
  end
endmodule
