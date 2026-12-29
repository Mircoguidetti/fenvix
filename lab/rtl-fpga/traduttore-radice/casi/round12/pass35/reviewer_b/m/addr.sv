module addr(input logic clk, input logic we, input logic [31:0] a, d, output logic [31:0] q, output logic bad); logic [31:0] r;
always_ff @(posedge clk) if (we && a[31:16] == 16'h4000 && a[15:12] == 4'h2) case (a[11:0]) 12'h010: r <= d; 12'h014: r <= r | d; 12'h018: r <= r & ~d; default: bad <= 1; endcase assign q = r; endmodule
