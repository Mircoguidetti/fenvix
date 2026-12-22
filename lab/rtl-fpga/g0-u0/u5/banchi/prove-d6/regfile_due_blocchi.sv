// Copia riscritta del regfile (revisore esterno del giro 6, rev-u5-est6/rf2.sv): la scrittura della memoria in un
// blocco suo senza reset, la lettura in un blocco con reset asincrono. Prova, non il chip del cliente.
module rf2 (input logic clk, input logic rst_n, input logic wr_en, input logic rd_en,
    input logic [3:0] addr, input logic [7:0] wdata, output logic [7:0] rdata);
    logic [7:0] mem [16];
    always_ff @(posedge clk) if (rst_n && wr_en) mem[addr] <= wdata;
    always_ff @(posedge clk, negedge rst_n) begin
        if (rst_n == 0) rdata <= '0;
        else if (!wr_en && rd_en) rdata <= mem[addr];
    end
endmodule
