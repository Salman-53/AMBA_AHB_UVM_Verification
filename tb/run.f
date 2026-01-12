// 64 bit option for AWS labs
-64

 -uvmhome /home/cc/mnt/XCELIUM2309/tools/methodology/UVM/CDNS-1.1d

// include directories
//*** add incdir include directories here

  -incdir /home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/wishbone_sv
  -incdir /home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/spi_sv
  -incdir /home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/tb

// compile files
//*** add compile files here

// spi UVC
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/spi_sv/spi_pkg.sv
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/spi_sv/spi_if.sv

// wb UVC
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/wishbone_sv/wb_pkg.sv
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/wishbone_sv/wb_if.sv

// DUT
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/dut/fifo4.v
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/dut/simple_spi_top.v

// hardware top
/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/tb/hw_top.sv

/home/cc/salman_ali/UVM_LABS/SPI_Verification/verification/tb/top.sv


+UVM_TESTNAME=exhaustive_seq_test
+UVM_VERBOSITY=UVM_FULL