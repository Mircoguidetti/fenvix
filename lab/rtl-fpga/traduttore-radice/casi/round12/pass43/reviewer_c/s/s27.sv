module s27(input clk, input [4:0] a, output logic [15:0] q); // localparam table from $sin through function
 function automatic logic [15:0] f(int i); real x; x = $sin(3.14159*i/32.0)*32767.0; return 16'(int'(x)); endfunction logic [15:0] r[32]; for (genvar g=0;g<32;g++) begin localparam logic [15:0] V = f(g); assign r[g] = V; end always_ff @(posedge clk) q <= r[a]; endmodule
