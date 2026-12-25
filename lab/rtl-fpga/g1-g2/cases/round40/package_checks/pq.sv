// a package with a function that the chip never calls: its index can leave the vector, and nothing is lost
package pq_pkg;
  function automatic logic one(input logic [7:0] v, input logic [3:0] i); return v[i]; endfunction
  function automatic logic [7:0] inc(input logic [7:0] v); return v + 8'd3; endfunction
endpackage
module pq(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always_ff @(posedge clk) q <= pq_pkg::inc(d);
endmodule
