module k17(input clk, rst_n, input [7:0] d, output logic [7:0] q); // nested generate if and case, localparam type
parameter MODE = "FAST"; localparam type T = logic [7:0]; T r; generate if (MODE == "FAST") begin : f always_ff @(posedge clk or negedge rst_n) if (~rst_n) r <= T'(0); else r <= d; end else begin : s assign r = d; end endgenerate assign q = r; endmodule
