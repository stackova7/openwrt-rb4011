REQUIRE_IMAGE_METADATA=1

rb4011_refuse_nand_upgrade() {
	echo "This RB4011 uses a RouterBOOT kernel UBI and separate persistent data."
	echo "No standard sysupgrade image is produced for this storage layout."
	return 1
}

platform_check_image() {
	rb4011_refuse_nand_upgrade
	return 1
}

platform_do_upgrade() {
	rb4011_refuse_nand_upgrade
	return 1
}
